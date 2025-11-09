import { useState } from 'react';

import Button from '@/components/common/Button';

interface Resource {
  id: string;
  name: string;
  type: 'pdf' | 'video' | 'document' | 'link';
  size?: string;
  uploadedAt: string;
  classroom: string;
}

function ResourcesList() {
  const [resources] = useState<Resource[]>([
    {
      id: '1',
      name: 'Math Workbook Chapter 5.pdf',
      type: 'pdf',
      size: '2.4 MB',
      uploadedAt: '2024-01-15',
      classroom: 'Mathematics',
    },
    {
      id: '2',
      name: 'Science Lab Video Tutorial',
      type: 'video',
      size: '45 MB',
      uploadedAt: '2024-01-14',
      classroom: 'Science',
    },
    {
      id: '3',
      name: 'History Timeline Document',
      type: 'document',
      size: '1.2 MB',
      uploadedAt: '2024-01-13',
      classroom: 'History',
    },
  ]);

  const [searchTerm, setSearchTerm] = useState('');
  const [filterType, setFilterType] = useState<string>('all');

  const filteredResources = resources.filter((resource) => {
    const matchesSearch = resource.name
      .toLowerCase()
      .includes(searchTerm.toLowerCase());
    const matchesType = filterType === 'all' || resource.type === filterType;
    return matchesSearch && matchesType;
  });

  const getIconForType = (type: string) => {
    switch (type) {
      case 'pdf':
        return '📄';
      case 'video':
        return '🎥';
      case 'document':
        return '📝';
      case 'link':
        return '🔗';
      default:
        return '📁';
    }
  };

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between">
        <div>
          <h1 className="text-3xl font-bold text-gray-900">Resources</h1>
          <p className="mt-1 text-sm text-gray-600">
            Browse and manage learning resources
          </p>
        </div>
        <Button variant="primary">
          <svg
            className="mr-2 h-5 w-5"
            fill="none"
            viewBox="0 0 24 24"
            stroke="currentColor"
          >
            <path
              strokeLinecap="round"
              strokeLinejoin="round"
              strokeWidth={2}
              d="M12 4v16m8-8H4"
            />
          </svg>
          Upload Resource
        </Button>
      </div>

      <div className="flex gap-4">
        <input
          type="text"
          placeholder="Search resources..."
          value={searchTerm}
          onChange={(e) => setSearchTerm(e.target.value)}
          className="flex-1 rounded-lg border border-gray-300 px-4 py-2"
        />
        <select
          value={filterType}
          onChange={(e) => setFilterType(e.target.value)}
          className="rounded-lg border border-gray-300 px-4 py-2"
        >
          <option value="all">All Types</option>
          <option value="pdf">PDF</option>
          <option value="video">Video</option>
          <option value="document">Document</option>
          <option value="link">Link</option>
        </select>
      </div>

      <div className="grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
        {filteredResources.map((resource) => (
          <div
            key={resource.id}
            className="rounded-lg border border-gray-200 bg-white p-6 shadow-sm hover:shadow-md"
          >
            <div className="flex items-start justify-between">
              <div className="flex items-start space-x-3">
                <span className="text-3xl">{getIconForType(resource.type)}</span>
                <div className="flex-1">
                  <h3 className="font-semibold text-gray-900">{resource.name}</h3>
                  <p className="mt-1 text-sm text-gray-600">{resource.classroom}</p>
                  <div className="mt-2 flex items-center space-x-4 text-xs text-gray-500">
                    <span>{resource.size}</span>
                    <span>{resource.uploadedAt}</span>
                  </div>
                </div>
              </div>
            </div>
            <div className="mt-4 flex space-x-2">
              <Button variant="outline" size="sm" className="flex-1">
                View
              </Button>
              <Button variant="outline" size="sm" className="flex-1">
                Download
              </Button>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}

export default ResourcesList;
